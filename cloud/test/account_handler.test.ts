import { describe, expect, it } from 'vitest'
import { DELETE_CONFIRMATION, handleAccountDelete, type AccountDeps } from '../lib/account_handler'

const TOKEN = 'eyJhbGciOiJFUzI1NiJ9.payload.signature'

function fakes(owner: string | null = 'u1') {
  const deleted: string[] = []
  const filesGone: string[] = []
  const deps: AccountDeps = {
    ownedBoards: async () => ['b1', 'b2'],
    deleteBoardFiles: async (b) => {
      filesGone.push(b)
    },
    whoAmI: async (bearer) => (bearer === TOKEN ? owner : null),
    deleteUser: async (id) => {
      deleted.push(id)
    },
  }
  return { deps, deleted, filesGone }
}

const req = (body: unknown, auth: string | null = `Bearer ${TOKEN}`) =>
  new Request('https://x/api/account/delete', {
    method: 'POST',
    headers: auth ? { authorization: auth } : {},
    body: JSON.stringify(body),
  })

describe('deleting the account', () => {
  it('deletes only the person the token belongs to, whatever the body names', async () => {
    const { deps, deleted, filesGone } = fakes()
    const res = await handleAccountDelete(req({ confirm: DELETE_CONFIRMATION, userId: 'someone-else' }), deps)
    expect(res.status).toBe(200)
    expect(deleted).toEqual(['u1'])
    expect(filesGone).toEqual(['b1', 'b2'])
  })

  it('refuses without a valid token or without the confirmation word', async () => {
    const { deps, deleted } = fakes()
    expect((await handleAccountDelete(req({ confirm: DELETE_CONFIRMATION }, null), deps)).status).toBe(401)
    expect((await handleAccountDelete(req({ confirm: DELETE_CONFIRMATION }, 'Bearer forged-token-xxxxxxxxxxxxxxxx'), deps)).status).toBe(401)
    expect((await handleAccountDelete(req({ confirm: 'yes' }), deps)).status).toBe(400)
    expect((await handleAccountDelete(req({}), deps)).status).toBe(400)
    expect(deleted).toEqual([])
  })
})
